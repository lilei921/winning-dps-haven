# ads_inp_obs_neo_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_obs_neo_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_产科新生儿汇总 |
| 字段数 | 20 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间维度键（分析维度-时间，基于birth_at转换） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `livebirth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 活产新生儿人次（出生体重≥400g） |
| 18 | `macrosomia_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 巨大儿人次（出生体重≥4000g） |
| 19 | `term_livebirth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月活产新生儿人次（分娩孕周≥37周） |
| 20 | `term_apgar_low_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 足月新生儿窒息人次（Apgar评分<7） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；20 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
