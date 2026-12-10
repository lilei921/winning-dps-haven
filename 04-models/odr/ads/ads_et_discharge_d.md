# ads_et_discharge_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_et_discharge_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_急诊(et)_急诊出院存活汇总表 |
| 字段数 | 15 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键（关联住院就诊模型） |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 10 | `ohca_alive_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 院前心脏骤停出院存活人次 |
| 11 | `ohca_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 院前心脏骤停出院人次 |
| 12 | `ihca_alive_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 院内心脏骤停出院存活人次 |
| 13 | `ihca_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 院内心脏骤停出院人次 |
| 14 | `eicu_sepshk_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | EICU脓毒性休克死亡出院人次 |
| 15 | `eicu_sepshk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | EICU脓毒性休克出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；15 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
