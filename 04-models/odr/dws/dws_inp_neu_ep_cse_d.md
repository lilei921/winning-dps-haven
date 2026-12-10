# dws_inp_neu_ep_cse_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_neu_ep_cse_d` |
| 对象类型 | TABLE |
| 表注释 | dws_神经系统(neu)_癫痫与惊厥性癫痫持续状态日粒度业务表 |
| 字段数 | 52 |
| 主键 | `hosp_scope_soid`, `sys_soid`, `encounter_id` |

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
| 14 | `admission_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 入院时间 |
| 15 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 16 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 死亡时间 |
| 17 | `oper_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术操作代理键 |
| 18 | `oper_code` | character varying | 64 | — | — | 否 | 否 | — | 手术操作代码 |
| 19 | `oper_name` | character varying | 256 | — | — | 否 | 否 | — | 手术操作名称 |
| 20 | `oper_type_name` | character varying | 128 | — | — | 否 | 否 | — | 手术类型 |
| 21 | `oper_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术开始时间 |
| 22 | `oper_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 手术结束时间 |
| 23 | `seizure_onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 惊厥发作开始时间 |
| 24 | `seizure_control_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 惊厥发作控制时间 |
| 25 | `diagnosis_confirmed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 癫痫确诊时间 |
| 26 | `ep_freq_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癫痫发作频率记录住院患者标志 |
| 27 | `ep_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院癫痫患者标志 |
| 28 | `ep_3m_aedstd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 近3月规范服用抗癫痫药物确诊3月及以上住院癫痫患者标志 |
| 29 | `ep_3m_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 确诊3月及以上住院癫痫患者标志 |
| 30 | `ep_aedsae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗癫痫药物严重不良反应住院癫痫患者标志 |
| 31 | `ep_etiex_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经影像学及脑电图学检查完成住院癫痫患者标志 |
| 32 | `ep_psyscr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精神行为共患病筛查住院癫痫患者标志 |
| 33 | `ep_wca_preg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 每年至少1次接受避孕或妊娠咨询育龄期女性住院癫痫患者标志 |
| 34 | `ep_wca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 育龄期女性住院癫痫患者标志 |
| 35 | `dth_ep_ele_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癫痫择期手术后在院死亡标志 |
| 36 | `ep_ele_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院行癫痫择期手术患者标志 |
| 37 | `ep_surg_comp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癫痫手术后并发症患者标志 |
| 38 | `ep_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院行癫痫手术患者标志 |
| 39 | `ep_surg_path_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 癫痫手术后病理明确患者标志 |
| 40 | `ep_surg_aedcont_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院继续抗癫痫药物癫痫手术患者标志 |
| 41 | `cse_ctrl1h_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接诊后1小时内发作控制惊厥性癫痫持续状态患者标志 |
| 42 | `cse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院惊厥性癫痫持续状态患者标志 |
| 43 | `cse_initrx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初始治疗标准方案惊厥性癫痫持续状态患者标志 |
| 44 | `rcse_anesrx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 麻醉药物应用难治性惊厥性癫痫持续状态患者标志 |
| 45 | `rcse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院难治性惊厥性癫痫持续状态患者标志 |
| 46 | `rcse_intub_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 气管插管或机械通气难治性惊厥性癫痫持续状态患者标志 |
| 47 | `cse_eegmon_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院24小时内脑电监测完成惊厥性癫痫持续状态患者标志 |
| 48 | `cse_nimg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院72小时内神经影像检查完成惊厥性癫痫持续状态患者标志 |
| 49 | `cse_csf_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院72小时内脑脊液检查完成惊厥性癫痫持续状态患者标志 |
| 50 | `cse_etiol_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间病因明确惊厥性癫痫持续状态患者标志 |
| 51 | `dth_cse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 惊厥性癫痫持续状态在院死亡标志 |
| 52 | `cse_dth30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院30天内死亡惊厥性癫痫持续状态患者标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；52 列，主键 hosp_scope_soid, sys_soid, encounter_id。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
