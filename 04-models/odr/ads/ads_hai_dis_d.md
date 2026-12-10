# ads_hai_dis_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_hai_dis_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医院感染(hai)_出院患者抗菌药物与病原学汇总表（关联住院就诊模型） |
| 字段数 | 28 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（当前科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 15 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `hai_dis_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院死亡标志人次 |
| 19 | `hai_dis_key_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重点抗菌药物标志出院人次 |
| 20 | `hai_dis_combined_key_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 联合重点抗菌药物标志出院人次 |
| 21 | `hai_dis_pre_etiol_send_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 治疗前病原学送检标志出院人次 |
| 22 | `hai_dis_systemic_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 使用抗菌药物（全身给药）出院人次 |
| 23 | `hai_dis_abx_treat_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 使用抗菌药物治疗出院人次 |
| 24 | `hai_dis_abx_treat_pre_etiol_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 使用抗菌药物治疗前送检出院人次 |
| 25 | `hai_dis_surgery_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术出院人次 |
| 26 | `hai_dis_surgery_ssi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 手术部位感染出院人次 |
| 27 | `hai_dis_wound_i_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | Ⅰ类切口手术出院人次 |
| 28 | `hai_dis_wound_i_ssi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | Ⅰ类切口手术部位感染出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；28 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
