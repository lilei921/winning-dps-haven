# ads_icu_adm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_icu_adm_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_重症医学(ICU)_入区统计 |
| 字段数 | 24 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（入区时间(ADM.adm_at)） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | now() | ETL时间 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 省份地址代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 城市地址代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 区县地址代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院方式代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 18 | `icu_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU收治患者人次/ICU入区人次 |
| 19 | `apache_gt15_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU后首次APACHEII评分≥15分人次 |
| 20 | `sepsis_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克人次 |
| 21 | `bundle_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克并完成bundle人次 |
| 22 | `bundle_1h_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克并完成1hbundle人次 |
| 23 | `bundle_3h_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克并完成3hbundle人次 |
| 24 | `bundle_6h_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入ICU诊断为感染性休克并完成6hbundle人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；24 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
