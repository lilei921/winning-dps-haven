# ads_endo_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_endo_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | 内分泌科人力资源配置汇总表 |
| 字段数 | 9 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 18 | 0 | 否 | 否 | — | 医院键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间键 |
| 3 | `dept_key` | numeric | — | 18 | 0 | 否 | 否 | — | 科室键 |
| 4 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 6 | `endo_doctor_qty` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌专科医师在岗人月数 |
| 7 | `endo_nurse_qty` | numeric | — | 4 | 0 | 否 | 否 | — | 内分泌科病区护士在岗人月数 |
| 8 | `clinic_days` | numeric | — | 10 | 0 | 否 | 否 | — | 内分泌科开放床位数（张） |
| 9 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；9 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
