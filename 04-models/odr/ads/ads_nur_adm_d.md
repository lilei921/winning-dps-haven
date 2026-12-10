# ads_nur_adm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_adm_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_护理入院汇总表 |
| 字段数 | 19 |
| 主键 | `encounter_type_key`, `sys_soid`, `hospital_soid`, `dept_key`, `hospital_key`, `time_key`, `discharge_diag_key`, `discharge_outcome_key`, `ward_key`, `doctor_key`, `current_medical_group_key`, `medinsur_category_key`, `addr_county_key`, `addr_city_key`, `addr_province_key`, `gender_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（入院时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 当前科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 是 | 是 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 是 | 是 | — | 性别代理键 |
| 9 | `addr_province_key` | numeric | — | 19 | 0 | 是 | 是 | — | 地址-省(自治区、直辖市)代理键 |
| 10 | `addr_city_key` | numeric | — | 19 | 0 | 是 | 是 | — | 地址-市(地区、州)代理键 |
| 11 | `addr_county_key` | numeric | — | 19 | 0 | 是 | 是 | — | 地址-县(区)代理键 |
| 12 | `medinsur_category_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医保类别代理键 |
| 13 | `current_medical_group_key` | numeric | — | 19 | 0 | 是 | 是 | — | 当前医疗组代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 是 | 是 | — | 当前床位医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 是 | 是 | — | 当前病区代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 是 | 是 | — | 出院诊断代理键 |
| 18 | `day_shift_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 白班新入院人次 |
| 19 | `night_shift_adm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 夜班新入院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；19 列，主键 encounter_type_key, sys_soid, hospital_soid, dept_key, hospital_key, time_key, discharge_diag_key, discharge_outcome_key, ward_key, doctor_key, current_medical_group_key, medinsur_category_key, addr_county_key, addr_city_key, addr_province_key, gender_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
