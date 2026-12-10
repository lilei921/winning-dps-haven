# ads_nur_icu_reintub_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_nur_icu_reintub_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_护理(nur)_ICU气管导管非计划拔管与再插管口径前置汇总表 |
| 字段数 | 18 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（拔管事件发生时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键（就诊模型当前科室，科室类别=重症医学科） |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 9 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 10 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省(自治区、直辖市)代理键 |
| 11 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市(地区、州)代理键 |
| 12 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县(区)代理键 |
| 13 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 14 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 15 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 16 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 17 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 18 | `icu_upe_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU气管导管非计划拔管例次数（分母，CSV标记"相同"） |
| 19 | `icu_reintub24_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | ICU气管导管非计划拔管后24h内再插管例次数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；18 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
