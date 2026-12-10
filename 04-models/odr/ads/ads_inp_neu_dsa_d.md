# ads_inp_neu_dsa_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_neu_dsa_d` |
| 对象类型 | TABLE |
| 表注释 | ads_神经系统(neu)_脑血管造影术汇总 |
| 字段数 | 22 |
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
| 15 | `dsa_preimg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前无创影像评估完成脑血管造影术患者例数 |
| 16 | `dsa_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 脑血管造影术患者例数 |
| 17 | `dsa_niocm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中非离子型对比剂使用脑血管造影术患者例数 |
| 18 | `dsa_phase_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 靶血管造影显示时相完整脑血管造影术患者例数 |
| 19 | `dsa_pos_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 造影异常发现脑血管造影术患者例数 |
| 20 | `dsa_scompl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重并发症发生脑血管造影术患者例数 |
| 21 | `dsa_pcompl_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间穿刺点并发症发生脑血管造影术患者例数 |
| 22 | `dth_dsa_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 脑血管造影术后住院死亡患者例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；22 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
