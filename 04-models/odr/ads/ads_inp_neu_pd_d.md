# ads_inp_neu_pd_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_neu_pd_d` |
| 对象类型 | TABLE |
| 表注释 | ads_神经系统(neu)_帕金森病汇总 |
| 字段数 | 27 |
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
| 15 | `pd_stddx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | MDS或中国PD诊断标准使用住院帕金森病患者例数 |
| 16 | `pd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院帕金森病患者例数 |
| 17 | `pd_mrict_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 头颅MRI或CT检查完成住院帕金森病患者例数 |
| 18 | `pd_ldopa_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 急性左旋多巴试验评测完成住院帕金森病患者例数 |
| 19 | `pd_hyst_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床分期完成住院帕金森病患者例数 |
| 20 | `pd_updrs_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 全面神经功能缺损评估完成住院帕金森病患者例数 |
| 21 | `pd_mcscr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 运动并发症筛查完成住院帕金森病患者例数 |
| 22 | `pd_cogscr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 认知功能障碍筛查完成住院帕金森病患者例数 |
| 23 | `pd_ohscr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 体位性低血压筛查完成住院帕金森病患者例数 |
| 24 | `pd_mc_dbs_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | DBS适应症筛选评估完成合并运动并发症住院帕金森病患者例数 |
| 25 | `pd_mc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 合并运动并发症住院帕金森病患者例数 |
| 26 | `pd_rehab_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 康复评估完成住院帕金森病患者例数 |
| 27 | `pd_adscr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 焦虑抑郁症状筛查完成住院帕金森病患者例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；27 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
