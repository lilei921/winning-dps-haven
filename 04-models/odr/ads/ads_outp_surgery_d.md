# ads_outp_surgery_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_surgery_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_OUTP_SURGERY_D_门诊手术日汇总表 |
| 字段数 | 12 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（手术结束时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `surgeon_doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 手术医生代理键 |
| 9 | `surgery_level` | character varying | 64 | — | — | 否 | 否 | — | 手术级别（一级/二级/三级/四级） |
| 10 | `complication_type` | character varying | 128 | — | — | 否 | 否 | — | 并发症类型（感染/出血/切口裂开/神经损伤/器官损伤等） |
| 11 | `outp_surgery_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊手术台次 |
| 12 | `outp_surgery_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊手术并发症台次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；12 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
