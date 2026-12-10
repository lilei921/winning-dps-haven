# ads_inp_phm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_phm_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_住院药学服务出院人次汇总表 |
| 字段数 | 32 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `infusion_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受输注出院人次 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院科室代理键 |
| 5 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 6 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 7 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 9 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 10 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 11 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 12 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 13 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 16 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院结局代理键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 19 | `order_review_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 用药医嘱点评人次 |
| 20 | `order_reasonable_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 用药医嘱合理人次 |
| 21 | `key_drug_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重点监控药品使用人次 |
| 22 | `key_drug_review_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重点监控药品点评人次 |
| 23 | `key_drug_reasonable_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 重点监控药品合理人次 |
| 24 | `phm_care_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 药学监护人次 |
| 25 | `ivf_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉输液人次 |
| 26 | `ivpump_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 静脉输液泵使用人次 |
| 27 | `ab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗菌药物使用人次 |
| 28 | `drug_use_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 已用药人次 |
| 29 | `c1_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | I类切口手术人次 |
| 30 | `c1_iv_ab_prev_le24h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | I类切口手术预防用抗菌药物≤24h人次 |
| 31 | `c2_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | II类切口手术人次 |
| 32 | `c2_iv_ab_prev_le24h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | II类切口手术预防用抗菌药物≤24h人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；32 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
